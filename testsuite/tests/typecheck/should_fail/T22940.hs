
import Prelude  -- prelude-imports: no dump; list the names by hand
x :: [(Int, Char)]
x = [ (a, b) | a <- [0 ..] | b <- "abcd", even a ]
