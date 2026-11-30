import Control.Monad (fail, (>>=), (>>))
import Prelude (fromRational)
import Data.List (map)
import Data.Bool ((&&), (||))
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import Data.Ord (Ord((<)))
import Text.Show (Show)
import Prelude (Fractional(recip, (/)), Integer,
                Integral(div, divMod, mod, quot, quotRem, rem, toInteger),
                Num(abs, fromInteger, negate, signum, (*), (+), (-)),
                Real(toRational), RealFrac(truncate), realToFrac)
import Distribution.Simple
main = defaultMain
