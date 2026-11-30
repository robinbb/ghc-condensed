
module T12973 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromRational, negate)

import qualified Prelude as P
import GHC.Exts

class Num (a :: TYPE r) where
  (+) :: a -> a -> a
  fromInteger :: P.Integer -> a

foo :: forall r (a :: TYPE r). Num a => a
foo = 3 + 4


