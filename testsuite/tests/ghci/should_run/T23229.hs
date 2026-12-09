import Data.Bool (Bool)
import Prelude (Num((+), (*), abs, signum, fromInteger, negate))
import Prelude (error)
instance Num Bool where
  (+) = error "+: not implemented"
  (*) = error "*: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"
  fromInteger = error "fromInteger: not implemented"
  negate = error "negate: not implemented"
