import Algorithms
import Foundation

struct Day04: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  var entities: [String] {
    data.split(omittingEmptySubsequences: true, whereSeparator: \.isNewline).map
    { String($0) }
  }

  /*
   --- Day 4: Perilous Pier ---

   The ever-growing train slowly rolls to a stop near an array of shipping containers at the top secret North Pole port. Although these containers surely hold many useful things, the Elves are specifically looking for a shipment of parabolas.

   The shipping containers are normally well-organized, but things have fallen into mild disarray due to the recent weather. Even the barcodes on the shipping containers have been too damaged to read clearly!

   You'll need to repair the shipping container barcodes before you can track down the parabolas. You go to make a list of all of the existing barcodes, but one of the Elves seems to have anticipated this situation and has already put together the list (your puzzle input) for you.

   Each line of text in the list represents a single barcode. Barcodes consist of an ordered list of any of six colors: red (r), orange (o), yellow (y), green (g), blue (b), and violet (v).

   However, none of the barcodes are in good condition, and parts of the barcodes can't be read at all; whenever a color can't be determined, a question mark (?) is given instead.

   For example:

   rgbrgbrgbr
   ?rv
   o??v???y
   ??bg?v??
   ??b?????
   ???

   Because of the damage, all of the barcodes need to be reprinted. There is a barcode printer available, but it costs money to use due to a licensing agreement nobody can quite remember.

   Strangely, the barcode printer charges money per instruction and not based on the length of the barcode being printed. Each instruction consists of a single color, and once you push "print", it will repeat that list of instructions until it has produced a barcode of the desired length. (Once a barcode is printed, the printer's memory is cleared automatically, so you can't reuse instructions between barcodes.)

   So, to produce the barcode rgbrgbrgbr, you could provide the printer with the instructions rgbrgbrgbr, but that would be more expensive than necessary. Instead, you'll need to give it the shortest sequence of instructions possible. If you provide the printer with merely rgb, then it will repeat that sequence until the correct length is reached, producing exactly the desired output of rgbrgbrgbr (the final gb or any future rgbs are cut off automatically). So, the fewest instructions you could give the barcode printer to produce rgbrgbrgbr is 3.

   The next barcode, ?rv, contains an illegible color. These colors probably weren't important anyway, so you can have the barcode printer produce any color you like in those positions. So, while instructions like orv would cause the barcode to produce output matching the two known colors in the correct positions, you can be more efficient; the instructions vr would cost only 2 and produce the barcode vrv (cutting off the next rvrvrvr...), matching all of the known colors in the barcode you're trying to replace.

   The barcode o??v???y requires a minimum of five instructions to reproduce, such as ovyvo. These instructions would cause the barcode printer to produce ovyvoovy.

   The barcode ??bg?v?? requires a minimum of four instructions; one way to do this is with bvbg, producing bvbgbvbg.

   The barcode ??b????? requires a minimum of one instruction, b, which produces bbbbbbbb.

   The fully-illegible barcode ??? can be replaced by sending the printer any instructions, so the minimum number of required instructions is one (like, for example, r, which would produce rrr).

   So, in this example, the total number of instructions required to produce every barcode is 16 (3 + 2 + 5 + 4 + 1 + 1).

   Figure out the fewest number of instructions required to reprint each barcode in the list. What is the total number of required instructions?
   */
  func part1() -> Any {
    let barcodes = Barcodes(data: entities)
    let result = barcodes.getTotalInstructionCount()
    return result
  }

  /*
   --- Part Two ---

   You give the Elves the barcode printer instructions, but there seems to have been a miscommunication. That document they gave you wasn't a list of barcodes - it was one barcode. They aren't sure how all the random newlines got in there.

   Start by removing all of the newlines in your document; this will leave you with the actual, very long barcode that needs reprinting. For example, suppose you were originally given this document:

   rro??
   ?g
   ?g???
   ??r?????
   ??g?
   ??
   yy?v?o
   ???v
   b?g??
   ?y??v?or
   ????r?o
   ??
   ?????
   ?r??v?r

   Removing the extra whitespace leaves you with this long barcode:

   rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r

   You still need to find the shortest sequence of instructions which causes the printer to eventually produce the barcode. In this example, this requires a minimum of 16 instructions, such as rrovbrgogryybvro.

   What is the fewest number of instructions required to reprint the single giant barcode?
   */
  func part2() -> Any {
    var longBarCode = ""
    for line in entities {
      longBarCode.append(line)
    }
    let newBarCodeArray: [String] = [longBarCode]
    let barcodes = Barcodes(data: newBarCodeArray)
    let result = barcodes.getTotalInstructionCount()
    return result
  }

  struct Barcodes {
    let barcodes: [String]

    init(data: [String]) {
      self.barcodes = data
    }

    func generateBarcode(using instructions: String, length: Int) -> String {
      let result = String(
        String(repeating: instructions, count: length / instructions.count + 1)
          .prefix(length)
      )
      return result
    }

    func minInstructions(for barcode: String) -> Int {
      let length = barcode.count
      let chars = Set(barcode).subtracting("?")
      let minLength = chars.count
      if minLength <= 1 {
        return 1
      }
      for per in minLength...length {
        if fitsSequence(barcode: barcode, period: per) {
          return per
        }
      }
      print("Could Not find instruction for barcode: \(barcode)")
      return 0
    }

    func fitsSequence(barcode: String, period: Int) -> Bool {
      var slot: [Character?] = Array(repeating: nil, count: period)
      let barCodeArray: [Character] = Array(barcode)
      for i in 0..<barCodeArray.count {
        let c = barCodeArray[i]
        if c == "?" {
          continue
        }
        // fill each period position with character c if nil. If not and the character does not match
        // then the the patern does not follow the sequence.
        let pos = i % period
        if slot[pos] == nil {
          slot[pos] = c
        } else if slot[pos] != c {
          return false
        }
      }
      return true
    }

    func getTotalInstructionCount() -> Int {
      barcodes.map(minInstructions).reduce(0, +)
    }

  }

}
