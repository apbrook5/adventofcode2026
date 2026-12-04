import Algorithms

struct Day03: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  var entities: [String] {
    data.split(omittingEmptySubsequences: true, whereSeparator: \.isNewline).map { String($0) }
  }

  /*
   --- Day 3: Foggy Forest ---

   The train comes to a stop in a large, misty forest. The Elves are here for petrichor, and they need the highest quality petrichor possible. The best petrichor comes from natural forests, but the Elves are having trouble remembering whether this part of the forest is natural or artificial.

   The local afforestation protocols call for trees in artificial forests to be somewhat evenly spaced, causing them to sometimes appear in predictable arrangements. Even if the forest has been left unattended for a while, these predictable arrangements can sometimes still be detected.

   That's where you come in. The Elves hand you a map of all of the trees in the area (your puzzle input).

   The map is a grid where each position either contains a tree (#) or just ground (.). Your job is to count the number of times that four trees occur exactly at the four corners of a grid-aligned square.

   For example, each of these small maps contains one square:

   #...#
   .....
   .....
   .....
   #...#

   .#..#
   .....
   .....
   .#..#
   .....

   .....
   .....
   .##..
   .##..
   .....

   #.###
   .##.#
   ##.##
   .#.#.
   .##.#

   These maps each contain two squares:

   #..#
   .##.
   .##.
   #..#

   #...#
   .....
   ..#.#
   .....
   #.#.#

   #...#..
   .......
   ..#...#
   .......
   #...#..
   .......
   ..#...#

   .##..
   .##.#
   .....
   #.##.
   ..##.

   This map contains 5 squares (four small and one large):

   #.#.#
   .....
   #.#.#
   .....
   #.#.#

   This map contains 30 squares:

   #####
   #####
   #####
   #####
   #####

   Analyze your map of all the trees in the area. How many squares does the map contain?
   */
  func part1() -> Any {
    let treeMap = ForestMap(data: entities)
    let result = treeMap.countTreeSquares()
    return result
  }

  /*
   --- Part Two ---

   As you're finishing your analysis, one of the Elves points out that the local afforestation protocols don't actually require that the trees be planted in a grid-aligned way. The resulting squares might be rotated!

   Your job is once again to count squares, but now, you'll need to include squares at any rotation. For example, these maps each contain one square:

   #...#
   .....
   .....
   .....
   #...#

   .#...
   ....#
   .....
   #....
   ...#.

   ..#..
   .....
   #...#
   .....
   ..#..

   ....#..
   .......
   #......
   .......
   ......#
   .......
   ..#....

   These maps each contain 6 squares (four small squares, a medium square, and a large square):

   #..#..#
   .......
   .......
   #..#..#
   .......
   .......
   #..#..#

   ..#....
   ....#..
   .#....#
   ...#...
   #....#.
   ..#....
   ....#..

   This map contains 5 squares:

   #.###
   .##.#
   ##.##
   .#.#.
   .##.#

   This map contains 196 squares:

   #######
   #######
   #######
   #######
   #######
   #######
   #######

   Analyze your map again. Allowing for rotated squares, how many squares does the map contain?
   */
  func part2() -> Any {
    let treeMap = ForestMap(data: entities)
    let result = treeMap.countTreeSquaresAllRotations()
    return result
  }

  struct Coordinate: Hashable, Comparable {
    let x: Int
    let y: Int

    init(_ x: Int, _ y: Int) {
      self.x = x
      self.y = y
    }

    static func + (lhs: Coordinate, rhs: Coordinate) -> Coordinate {
      .init(lhs.x + rhs.x, lhs.y + rhs.y)
    }

    static func + (lhs: Coordinate, rhs: Int) -> Coordinate {
      .init(lhs.x + rhs, lhs.y + rhs)
    }

    static func - (lhs: Coordinate, rhs: Coordinate) -> Coordinate {
      .init(lhs.x - rhs.x, lhs.y - rhs.y)
    }

    static func < (lhs: Coordinate, rhs: Coordinate) -> Bool {
      lhs.y == rhs.y ? lhs.x < rhs.x : lhs.y < rhs.y
    }

    static func == (lhs: Coordinate, rhs: Coordinate) -> Bool {
      lhs.x == rhs.x && lhs.y == rhs.y
    }

    func getSquare(withDeltaSize size: Int) -> Set<Coordinate> {
      let topLeft = self
      let topRight = self + Coordinate(size, 0)
      let bottomRight = self + Coordinate(size, size)
      let bottomLeft = self + Coordinate(0, size)
      return Set([topLeft, topRight, bottomRight, bottomLeft])
    }

  }

  struct TreeSquare: Hashable {
    let topLeft: Coordinate
    let dx: Int
    let dy: Int

    init(topLeft: Coordinate, dx: Int) {
      self.topLeft = topLeft
      self.dx = dx
      self.dy = 0
    }

    init(topLeft: Coordinate, dx: Int, dy: Int) {
      self.topLeft = topLeft
      self.dx = dx
      self.dy = dy
    }

    func getCorners() -> Set<Coordinate> {
      let topRight = topLeft + Coordinate(dx, dy)
      let bottomLeft = topLeft + Coordinate(-dy, dx)
      let bottomRight = bottomLeft + Coordinate(dx, dy)
      return Set([self.topLeft, topRight, bottomLeft, bottomRight])
    }

  }

  struct ForestMap {
    var mapSize: Int = 0
    var trees: Set<Coordinate> = []

    init(data: [String]) {
      self.mapSize = data.count
      for (y, line) in data.enumerated() {
        for (x, char) in line.enumerated() {
          if char == "#" {
            let coord = Coordinate(x, y)
            trees.insert(coord)
          }
        }
      }
    }

    func countTreeSquares() -> Int {
      var treeSquares: Set<TreeSquare> = []
      let trees: [Coordinate] = self.trees.sorted(by: <)
      for tree in trees {
        let x = tree.x
        let y = tree.y
        let maxSize = self.mapSize - x - 1
        if maxSize >= 1 {
          for deltaSize in 1...maxSize {
            let topRight = Coordinate(x + deltaSize, y)
            // check if there is a tree in the topRight corner
            if self.trees.contains(topRight) {
              let topLeft = tree
              let possTreeSquare = TreeSquare(topLeft: topLeft, dx: deltaSize)
              // check if trees contains all the corners
              let possTreeCorners = possTreeSquare.getCorners()
              if self.trees.isSuperset(of: possTreeCorners) {
                // valid square
                treeSquares.insert(possTreeSquare)
              }
            }
          }
        }
      }
      return treeSquares.count
    }

    func countTreeSquaresAllRotations() -> Int {
      var treeSquares: Set<TreeSquare> = []
      let treesSorted: [Coordinate] = self.trees.sorted(by: <)
      for tree in treesSorted {
        let x = tree.x
        let y = tree.y
        let maxSizeX = self.mapSize - x - 1
        // maxSizeY can not be greater than x (or lowerLeft would be negative)
        let maxSizeY = x
        if maxSizeX >= 1, maxSizeY >= 0 {
          for dx in 1...maxSizeX {
            for dy in 0...maxSizeY {
              let topRight = Coordinate(x + dx, y + dy)
              if self.trees.contains(topRight) {
                let topLeft = tree
                let possTreeSquare = TreeSquare(
                  topLeft: topLeft,
                  dx: dx,
                  dy: dy
                )
                let possTreeCorners = possTreeSquare.getCorners()
                if self.trees.isSuperset(of: possTreeCorners) {
                  treeSquares.insert(possTreeSquare)
                }
              }
            }
          }
        }
      }
      return treeSquares.count
    }

  }

}
