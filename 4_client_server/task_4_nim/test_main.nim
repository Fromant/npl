import std/unittest
import main

suite "Reverse text":
  test "empty and single-character strings":
    check reverseText("") == ""
    check reverseText("x") == "x"

  test "spaces, punctuation and delimiter":
    check reverseText(" hello: ! ") == " ! :olleh "

  test "Cyrillic and emoji":
    check reverseText("Привет🙂") == "🙂тевирП"

  test "combining mark stays with its letter":
    check reverseText("e\u0301x") == "xe\u0301"
