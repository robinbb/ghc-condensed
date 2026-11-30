
module RepPolyApp where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Kind
import GHC.Exts
import Prelude ( undefined )

foo :: forall rep (a :: TYPE rep). ( a -> a ) -> a
foo f = f ( undefined :: a )
