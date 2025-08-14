// UnitHelper.swift
import Foundation

/// kg -> lb
@inline(__always)
func toLb(value: Double, unit: String) -> Double {
    unit.lowercased() == "kg" ? value * 2.20462262185 : value
}
/// lb -> kg（用不到可以保留）
@inline(__always)
func toKg(value: Double, unit: String) -> Double {
    unit.lowercased() == "lb" ? value * 0.45359237 : value
}
