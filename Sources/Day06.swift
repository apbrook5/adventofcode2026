import Algorithms

struct Day06: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  var entities: [String] {
    data.split(omittingEmptySubsequences: true, whereSeparator: \.isNewline).map
    { String($0) }
  }

  /*
   --- Day 6: Obscured Airfield ---

   Visibility from the storms is so bad that you don't even notice the towering control tower until you're almost right next to it. Although there haven't been any planes in or out recently, an entire delivery of pixie dust is still here from one of the last planes that made it in. Since it's not a very safe substance to handle, the Elves shoo you away while they transfer it to the train.

   Because no planes are flying, the airfield staff are taking this opportunity to install a completely new airfield lighting system. The lighting system is a large, square grid of lights; each light is connected to the orthogonally (not diagonally) adjacent lights by wires.

   There's just one problem: the lighting system is currently all tangled up, and the Elves are having trouble untangling it. Fortunately, it comes with an instruction manual (your puzzle input) which describes which lights are connected to which other lights.

   For example, suppose you had the following instruction manual:

   7-8
   6-9,8
   1-4,6
   5-7,6,2
   9-2,4
   3-1
   8-3

   Each line of text contains the ID of a light, a dash, and then a comma-separated list of other light IDs that the first light is connected to. So, the line 7-8 means "light 7 is connected to light 8", while the line 5-7,6,2 means "light 5 is connected to light 7, light 6, and light 2" (but says nothing about whether lights 7, 6, or 2 are connected with each other). Connections aren't directional; 1-2 means the same thing as 2-1.

   Visually, the above example unfolds into the following shape:

   4--9--2
   |  |  |
   1--6--5
   |  |  |
   3--8--7

   To begin, the Elves would like to know the ID of the light which is exactly in the middle of the grid. In the above example, the ID of the light in the middle of the grid is 6.

   Analyze the wire connections described in the instruction manual. What is the ID of the light which is exactly in the middle of the grid?
   */
  func part1() -> Any {
    let grid = AirportLights(data: entities)
    let center = grid.findCenter()
    return center
  }

  /*
   --- Part Two ---

   Based on your analysis, the Elves start to untangle the giant grid of lights and wires. Directly connected lights are all the same distance apart, and the wires neatly form squares with lights at the corners. However, they quickly realize a new problem: they don't know the correct orientation for the grid!

   Fortunately, the lighting system also comes with a method that can be used to set up the grid in exactly the correct orientation by putting the lights with IDs 1, 2, and 3 at specific coordinates:

   The light with ID 1 goes at coordinates 47,30.
   The light with ID 2 goes at coordinates 29,59.
   The light with ID 3 goes at coordinates 56,35.

   After flipping and rotating the grid appropriately to line up those lights at the necessary positions, the lighting system is correctly oriented.

   In the above example, if you were to instead place the light with ID 1 at 11,20, place the light with ID 2 at 10,22, and place the light with ID 3 at 12,20, then the light with ID 7 would end up at coordinates 12,22. (This example uses much smaller coordinates for light IDs 1, 2, and 3 because it unfolds into a much smaller shape than your actual input. Your actual input should use the three coordinates in the list above.)

   Once the lighting system is correctly positioned, what are the coordinates of the light with ID 2026?
   */
  func part2() -> Any {
    let grid = AirportLights(data: entities)
    var knownLightCoords: [Int: Coordinates] = [1: Coordinates(47, 30), 2: Coordinates(29, 59), 3: Coordinates(56, 35)]
    var neededLight = 2026
    if entities.count < 10 {
      knownLightCoords = [1: Coordinates(11, 20), 2: Coordinates(10, 22), 3: Coordinates(12, 20)]
      neededLight = 7
    }
    let result = grid.findCoordinates(for: neededLight, knownCoordinates: knownLightCoords)
    return result.toString()
  }

  struct Coordinates: Hashable, Comparable {
    static func < (lhs: Coordinates, rhs: Coordinates) -> Bool {
      if lhs.x == rhs.x {
        return lhs.y < rhs.y
      }
      return lhs.x < rhs.x
    }
    
    var x: Int
    var y: Int

    init(_ x: Int, _ y: Int) {
      self.x = x
      self.y = y
    }

    func distance(to: Coordinates) -> (dx: Int, dy: Int) {
      let dx = x - to.x
      let dy = y - to.y
      return (dx, dy)
    }

    static func + (lhs: Coordinates, rhs: Coordinates) -> Coordinates {
      .init(lhs.x + rhs.x, lhs.y + rhs.y)
    }

    static func - (lhs: Coordinates, rhs: Coordinates) -> Coordinates {
      .init(lhs.x - rhs.x, lhs.y - rhs.y)
    }

    func toString() -> String {
      "(\(x),\(y))"
    }

    func rotate90() -> Coordinates {
      .init(-y, x)
    }
  }

  struct AirportLights {
    var lightConnections: [Int: Set<Int>] = [:]

    init(data: [String]) {
      for line in data {
        let parts = line.split(separator: "-")
        let from = Int(parts[0])!
        let conns = parts[1].split(separator: ",").compactMap { Int($0) }
        for conn in conns {
          lightConnections[from, default: []].insert(conn)
          lightConnections[conn, default: []].insert(from)
        }
      }
    }

    func findCenter() -> Int {
      var lights = lightConnections
      while lights.count > 1 {
          // all outside edges have only 3 or 2 connections
        let outEdges = lights.filter { $0.value.count <= 3 }
        for (light, _) in outEdges {
          lights.removeValue(forKey: light)
          for (light2, conns) in lights where conns.contains(light) {
            lights[light2]?.remove(light)
          }
        }
      }
      let (light, _) = lights.first!
      return light
    }

    func findCoordinates(for light: Int, knownCoordinates: [Int: Coordinates] ) -> Coordinates {
      guard knownCoordinates.count == 3 else { fatalError("expected 3 known coordinates") }
      let lights = lightConnections
        // find corners (lights wiht only 2 connections)
      let corners = lights.filter { $0.value.count == 2 }
      guard corners.count == 4 else { fatalError("expected 4 corners, found \(corners.count)") }
      let edges = lights.filter { $0.value.count <= 3 }
      var coord = Coordinates(0, 0)
      var dCoord = Coordinates(1, 0)
        // start with any corner and cycle around
        // changing direction 90 degrees anytime you hit another corner
        // until you reach the first corner again
      let cornerLights = Set(corners.keys)
        //let edgeLights =  Set(edges.keys)
      var remainingLights = Set(lights.keys)
      var foundLights: Set<Int> = []
      var remainingEdgeLights = edges
      let firstCorner: Int = cornerLights.sorted().first!
      remainingEdgeLights.removeValue(forKey: firstCorner)
      var nextLight: Int? = firstCorner
      var lightCoords: [Int: Coordinates] = [:]
      var coordLights: [Coordinates: Int] = [:]
      while nextLight != nil {
        lightCoords[nextLight!] = coord
        coordLights[coord] = nextLight!

        remainingEdgeLights.removeValue(forKey: nextLight!)
        if cornerLights.contains(nextLight!) && nextLight != firstCorner {
            // need to rotate
          dCoord = dCoord.rotate90()
        }
        coord = coord + dCoord
        nextLight = remainingEdgeLights.first(where: { $0.value.contains(nextLight!) })?.key
      }
        // found outside edges, now find remaining lights
      remainingLights.subtract(lightCoords.keys)
      foundLights.formUnion(lightCoords.keys)
      let maxCoord = coordLights.keys.max(by: <)!
      for y in 1..<maxCoord.y {
        for x in 1..<maxCoord.x {
          let coord = Coordinates(x, y)
          let upOneCoord = coord - Coordinates(0, 1)
          let upOneLight = coordLights[upOneCoord]!
          let connections = lights[upOneLight]!
            // only one remaining unfound connection should remain
          let remainingConnection = connections.subtracting(foundLights).first!
          lightCoords[remainingConnection] = coord
          coordLights[coord] = remainingConnection
          foundLights.insert(remainingConnection)
        }
      }
        // all light connections should be found
      let neededLightCoord = lightCoords[light]!
      let knownLights = knownCoordinates.keys.sorted(by: <)

      let light1 = knownLights[0]
      let light2 = knownLights[1]
      let light3 = knownLights[2]

      let light1Coord = lightCoords[light1]!
      let light2Coord = lightCoords[light2]!
      let light3Coord = lightCoords[light3]!

      let actLight1Coord = knownCoordinates[light1]!
      let actLight2Coord = knownCoordinates[light2]!
      let actLight3Coord = knownCoordinates[light3]!

      let u = light2Coord - light1Coord
      let v = light3Coord - light1Coord
      let w = neededLightCoord - light1Coord

      let bigU = actLight2Coord - actLight1Coord
      let bigV = actLight3Coord - actLight1Coord

      let det = u.x * v.y - u.y * v.x
      let a = w.x * v.y - w.y * v.x
      let b = u.x * w.y - u.y * w.x

      let x = actLight1Coord.x + (a * bigU.x + b * bigV.x) / det
      let y = actLight1Coord.y + (a * bigU.y + b * bigV.y) / det

      return Coordinates(x,y)
    }
  }

}
