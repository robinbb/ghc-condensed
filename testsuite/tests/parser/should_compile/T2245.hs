import Prelude (fromRational)
import Data.Function (($), (.))
import Data.Eq (Eq)
import Data.Ord (Ord((<)))
import Text.Read (Read, read)
import Text.Show (Show(show))
import System.IO (interact)
import Prelude (Fractional, Num)
default (T)

data T = T deriving (Eq, Ord, Read, Show)
instance Num T
instance Fractional T

main = interact $ show . (< 1e400) . read