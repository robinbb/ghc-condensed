module DRFHoleFits where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Int (Int)
import qualified DRFHoleFits_A as A

data T = MkT { foo :: Int }

bar = _ :: T -> Int
baz = _ :: A.S -> Int
