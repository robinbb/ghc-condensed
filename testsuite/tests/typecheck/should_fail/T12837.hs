
module T12837 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.TypeLits
import Data.Typeable

data K = K

instance Typeable K
instance KnownNat n
instance KnownSymbol n
