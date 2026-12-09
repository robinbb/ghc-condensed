import Prelude (fromRational)
import Data.Function (($), (.))
import Data.Eq (Eq)
import Data.Ord (Ord((<)))
import Text.Read (Read, read)
import Text.Show (Show(show))
import System.IO (interact)
import Prelude (Fractional(recip), Num((+), (*), abs, signum, fromInteger, negate))
import Prelude (error)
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