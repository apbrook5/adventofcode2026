import Algorithms

struct Day05: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  var entities: [String] {
    data.split(omittingEmptySubsequences: true, whereSeparator: \.isNewline).map
    { String($0) }
  }

  /*
   --- Day 5: Rhythmic Factory ---

   You exit the mountain pass and turn the corner to arrive at some kind of large manufacturing facility. Although the facility produces a vast assortment of useful components, what you're here for today is multiple large tanks of magic smoke.

   The Elves don't need any help loading the magic smoke onto the train, so you spend a few minutes exploring the interesting machines in the facility. In one room, a group of Elves is struggling to operate what appears to be a normal microwave.

   As you approach, you discover that the Elves are just trying to figure out how to input the appropriate cook time for their lunch. Once you're close enough to read the button labels, you immediately realize the problem: this isn't actually a normal microwave at all. It's a fancy microwave.

   Fancy microwaves are similar to normal microwaves. They have a screen which can display digits, and they have buttons that let you input the cook time. However, one important difference is that fancy microwaves have unusual buttons (for optimized product experience ergonomics, apparently).

   The screen initially displays the value 0. The available buttons (your puzzle input) might be any of the following, where A and B are placeholders for numbers:

   [A]: When pressed, appends A to the displayed value. (If the displayed value was 0, it is replaced with A instead.) So, if the screen currently shows 0, pushing [3] once would change the value to 3, and pushing it a second time would change the value to 33.
   [*A]: When pressed, multiplies the displayed value by A. If the screen currently shows 0, pushing [*11] once would leave the value as 0; if the screen currently shows 123, pushing [*11] would change the value to 1353.
   [/A]: When pressed, divides the displayed value by A, rounded down. If the screen currently shows 118, pushing [/7] would change the value to 16; pushing [/7] again would change the value to 2.
   [A->B]: When pressed, replaces all instances of A in the displayed value with B. If the screen currently shows 101, pushing [1->8] would change the value to 808. If the screen currently shows 0, pushing [0->8] would change the value to 8.
   [oct]: When pressed, replaces the displayed value with the digits of its octal representation. If the screen currently shows 123, pushing [oct] would change the value to 173; pushing [oct] a second time would change the value to 255.
   [bksp]: When pressed, removes the rightmost digit of the displayed value. (If the displayed value only had one digit, the value becomes 0 instead.) If the screen currently shows 26, pushing [bksp] would change the value to 2; pushing [bksp] a second time would change the value to 0, and pushing [bksp] again would leave the value as 0.
   Rather than call you every time they want to cook something in the microwave, the Elves would like to know every number that they can reach with at most three button presses (starting from the screen displaying 0).

   For example, suppose the fancy microwave had these buttons:

   [9] [*9] [/2] [1->9] [oct] [bksp]

   Starting from 0, you could obtain the following numbers with at most three button presses (where each number is followed by an example method to obtain it):

   0: (no buttons pushed)
   1: [9][oct][bksp]
   2: [9][/2][/2]
   4: [9][/2]
   5: [9][oct][/2]
   8: [9][*9][bksp]
   9: [9]
   11: [9][oct]
   13: [9][oct][oct]
   36: [9][/2][*9]
   40: [9][*9][/2]
   49: [9][9][/2]
   81: [9][*9]
   89: [9][*9][1->9]
   99: [9][9]
   119: [9][oct][9]
   121: [9][*9][oct]
   143: [9][9][oct]
   729: [9][*9][*9]
   819: [9][*9][9]
   891: [9][9][*9]
   999: [9][9][9]

   The sum of all of these numbers (counting each distinct number only once) is 4268.

   Considering just the buttons on the Elves' fancy microwave, what is the sum of every number reachable in at most three button presses?
   */
  func part1() -> Any {
    let microwave = Microwave(data: entities)
    let result = microwave.getUniqueNumberSum(buttonPresses: 3)
    return result
  }

  /*
   --- Part Two ---

   Sometimes, when their code is compiling, the Elves have time for more than three button presses. They'd like to know every number they can make using the buttons on the fancy microwave.

   Of course, even fancy microwaves have limits, regardless of what the fancy salespeople want you to believe. In this case, the fancy microwave's screen can only display at most four digits. As a safety feature, if a button would cause the value displayed by the screen to exceed four digits, that button instead does nothing.

   So, if the displayed value were 4096, pushing [*2] would change the value to 8192. However, pushing [*2] while the screen shows 8192 would have no effect, leaving the displayed value as 8192.

   Consider the above example again. Starting from 0, you could obtain many different numbers with any number of button presses. The sum of every distinct number you could obtain is 35332647.

   What is the sum of every number reachable in any number of button presses?

   */
  func part2() -> Any {
    let microwave = Microwave(data: entities)
    let result = microwave.getAllPossibleNumberSum()
    return result
  }

  enum ButtonType: String, CaseIterable, RawRepresentable {
    case append = ""
    case mutiply = "*"
    case divide = "/"
    case swap = "->"
    case oct = "oct"
    case bksp = "bksp"

    init?(rawValue: String) {
      if rawValue.contains("bksp") {
        self = .bksp
        return
      }
      if rawValue.contains("oct") {
        self = .oct
        return
      }
      if rawValue.contains("->") {
        self = .swap
        return
      }
      if rawValue.contains("/") {
        self = .divide
        return
      }
      if rawValue.contains("*") {
        self = .mutiply
        return
      }
      self = .append
    }

  }

  struct Button: Hashable {
    let type: ButtonType
    var a: Int = 0
    var b: Int = 0

    init(_ button: String) {
      if let type = ButtonType(rawValue: button) {
        self.type = type
      } else {
        self.type = .append
      }
      switch type {
      case .append:
        let valString = button.dropFirst().dropLast()
        if let val = Int(valString) {
          self.a = val
        }
      case .mutiply, .divide:
        let valString = button.dropFirst(2).dropLast()
        if let val = Int(valString) {
          self.a = val
        }
      case .swap:
        let vals = button.split(separator: "->")
        let aValString = vals[0].dropFirst()
        let bValString = vals[1].dropLast()
        if let aVal = Int(aValString) {
          self.a = aVal
        }
        if let bVal = Int(bValString) {
          self.b = bVal
        }
      case .oct, .bksp:
        break
      }
    }

    func evaluate(display: Int) -> Int {
      switch type {
      case .append:
        let displayString = String(display) + String(a)
        if let newDisplay = Int(displayString) {
          return newDisplay
        }
        return display
      case .mutiply:
        let newDisplay = display * a
        return newDisplay
      case .divide:
        let newDisplay = display / a
        return newDisplay
      case .swap:
        let displayString = String(display)
        let newDisplay = displayString.replacingOccurrences(
          of: String(a),
          with: String(b)
        )
        if let newDisplayInt = Int(newDisplay) {
          return newDisplayInt
        }
        return display
      case .oct:
        if let newDisplay = Int(String(display, radix: 8)) {
          return newDisplay
        } else {
          return display
        }
      case .bksp:
        let displayString = String(display)
        let newDisplay = String(displayString.dropLast())
        if let newDisplayInt = Int(newDisplay) {
          return newDisplayInt
        }
        return 0
      }
    }

  }

  struct Microwave {
    var instructions: [Button] = []

    init(data: [String]) {
      for line in data {
        let buttonTexts = line.split(separator: " ")
        for buttonText in buttonTexts {
          let button = Button(String(buttonText))
          instructions.append(button)
        }
      }
    }

    func permutationsWithRepetiton<T>(_ array: [T], count: Int) -> [[T]] {
      var result: [[T]] = [[]]
      for _ in 0..<count {
        result = result.flatMap { prefix in array.map { prefix + [$0] } }
      }
      return result
    }

    func getUniqueNumberSum(buttonPresses: Int) -> Int {
      var numbers: Set<Int> = []
      let allPresses = permutationsWithRepetiton(
        instructions,
        count: buttonPresses
      )
      for presses in allPresses {
        var display = 0
        for press in presses {
          let testDisplay = press.evaluate(display: display)
          if testDisplay <= 9999 {
            display = testDisplay
          }
        }
        numbers.insert(display)
      }
      print("Number Count \(numbers.count)")
      return numbers.reduce(0, +)
    }

    func getAllPossibleNumberSum() -> Int {
      var numbers: Set<Int> = [0]
      var previousNumberCount: Int = 0
      var previousStartNumbers: Set<Int> = []
      var buttonPresses: Int = 0
      while numbers.count > previousNumberCount {
        previousNumberCount = numbers.count
        buttonPresses += 1
        let newStartNumbers = numbers.subtracting(previousStartNumbers)
        for number in newStartNumbers {
          for instruction in instructions {
            let newNumber = instruction.evaluate(display: number)
            if newNumber <= 9999 {
              numbers.insert(newNumber)
            }
          }
        }
        previousStartNumbers = previousStartNumbers.union(newStartNumbers)
      }
      print("Button Presses: \(buttonPresses)")
      print("Number Count: \(numbers.count)")
      let result = numbers.reduce(0, +)
      return result
    }

  }

}
