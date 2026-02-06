//
//  AIBridgeService.swift
//  JRcalculator
//
//  AI Bridge client for natural language math processing.
//  Communicates with Python Ollama bridge server.
//

import Foundation
import Combine

// MARK: - Response Models

struct AICalculateResponse: Codable {
    let success: Bool
    let expression: String?
    let result: Double?
    let explanation: String?
    let error: String?
}

struct AIHealthResponse: Codable {
    let status: String
    let model: String
    let version: String
}

// MARK: - AI Bridge Errors

enum AIBridgeError: LocalizedError {
    case bridgeNotRunning
    case invalidResponse
    case serverError(String)
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .bridgeNotRunning:
            return "AI Bridge is not running. Start with: python ai-bridge/bridge.py"
        case .invalidResponse:
            return "Invalid response from AI Bridge"
        case .serverError(let message):
            return "AI Error: \(message)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}

// MARK: - AI Bridge Service

@MainActor
class AIBridgeService: ObservableObject {
    
    static let shared = AIBridgeService()
    
    private let baseURL = "http://127.0.0.1:5001"
    private let session: URLSession
    
    @Published private(set) var isAvailable = false
    @Published private(set) var lastError: String?
    
    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Health Check
    
    func checkHealth() async {
        do {
            guard let url = URL(string: "\(baseURL)/health") else {
                isAvailable = false
                return
            }
            
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                isAvailable = false
                return
            }
            
            let health = try JSONDecoder().decode(AIHealthResponse.self, from: data)
            isAvailable = health.status == "healthy"
            lastError = nil
            
        } catch {
            isAvailable = false
            lastError = error.localizedDescription
        }
    }
    
    // MARK: - Calculate
    
    func calculate(query: String) async throws -> AICalculateResponse {
        guard let url = URL(string: "\(baseURL)/calculate") else {
            throw AIBridgeError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["query": query]
        request.httpBody = try JSONEncoder().encode(body)
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw AIBridgeError.invalidResponse
            }
            
            let result = try JSONDecoder().decode(AICalculateResponse.self, from: data)
            
            if httpResponse.statusCode >= 400 {
                if let error = result.error {
                    throw AIBridgeError.serverError(error)
                }
                throw AIBridgeError.invalidResponse
            }
            
            return result
            
        } catch let error as AIBridgeError {
            throw error
        } catch is URLError {
            throw AIBridgeError.bridgeNotRunning
        } catch {
            throw AIBridgeError.networkError(error)
        }
    }
    
    // MARK: - Explain
    
    func explain(expression: String, result: Double) async throws -> String {
        guard let url = URL(string: "\(baseURL)/explain") else {
            throw AIBridgeError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "expression": expression,
            "result": result
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, _) = try await session.data(for: request)
        
        struct ExplainResponse: Codable {
            let success: Bool
            let explanation: String?
            let error: String?
        }
        
        let response = try JSONDecoder().decode(ExplainResponse.self, from: data)
        
        if let explanation = response.explanation {
            return explanation
        } else if let error = response.error {
            throw AIBridgeError.serverError(error)
        }
        
        throw AIBridgeError.invalidResponse
    }
}
