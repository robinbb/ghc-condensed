
module RepPolyApp where

import Prelude

import Data.Kind
import GHC.Exts

foo :: forall rep (a :: TYPE rep). ( a -> a ) -> a
foo f = f ( undefined :: a )
