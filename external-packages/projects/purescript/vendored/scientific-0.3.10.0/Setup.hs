import Control.Monad (fail, (>>=), (>>))
import Data.List (all, foldr, length, null, replicate, reverse, takeWhile,
                  (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right))
import Data.Bool (Bool(False, True), not, otherwise, (&&), (||))
import Data.Function (id, ($), (.))
import Data.Functor ((<$>))
import Control.Applicative (Applicative(pure, (<*>)))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord(compare, min, (<), (<=), (>), (>=)),
                 Ordering(EQ, GT, LT))
import Data.Bounded (Bounded(maxBound, minBound))
import Data.Enum (Enum(pred, succ))
import Data.Int (Int)
import Data.String (String)
import Data.Ratio (Rational)
import Text.Read (read, reads)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Double, Float, Fractional(fromRational, (/)), Integer,
                Integral(mod),
                Num(abs, fromInteger, negate, signum, (*), (+), (-)),
                Real(toRational), RealFloat(isInfinite),
                RealFrac(ceiling, floor, properFraction, round, truncate),
                error, even, fromIntegral, realToFrac, undefined, (^^), (^))
import Distribution.Simple
main = defaultMain
