-- !!! Test that a negative literal is one literal, built without 'negate'

import Data.Eq ((==))
import Data.Bool (Bool(False, True))
import Data.Eq (Eq)
import Text.Show (Show)
import System.IO (print)
import Prelude (Integer, Num(fromInteger, negate, (+), (*), abs, signum))
import Prelude (error)
main = print (minusTwo,trueOrFalse)

minusTwo = -2::N

trueOrFalse =
    case minusTwo of
      -2 -> True
      _ -> False

data N = Negate N | FromInteger Integer deriving (Eq,Show)

instance Num N where
  negate = Negate
  fromInteger = FromInteger
  (+) = error "+: not implemented"
  (*) = error "*: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"
