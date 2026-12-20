#!/usr/bin/env swift
import Foundation

// Share the wallpaper, typography and capture geometry with the marketing set.
let root = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
  .deletingLastPathComponent()
let renderer = Process()
renderer.executableURL = URL(fileURLWithPath: "/usr/bin/env")
renderer.arguments = [
  "swift", root.appendingPathComponent("docs/posters/generate-posters.swift").path, "--store",
]
try renderer.run()
renderer.waitUntilExit()
exit(renderer.terminationStatus)
