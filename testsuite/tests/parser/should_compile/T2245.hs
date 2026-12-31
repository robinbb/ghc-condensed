import Prelude
default (T)

data T = T deriving (Eq, Ord, Read, Show)
instance Num T where
  (+) = error "+: not implemented"
  (*) = error "*: not implemented"
  abs = error "abs: not implemented"
  signum = error "signum: not implemented"
  fromInteger = error "fromInteger: not implemented"
  negate = error "negate: not implemented"
instance Fractional T where
  fromRational = error "fromRational: not implemented"
  recip = error "recip: not implemented"

main = interact $ show . (< 1e400) . read