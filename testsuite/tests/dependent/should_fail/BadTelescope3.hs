
module BadTelescope3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data SameKind :: k -> k -> Type

type S a k (b :: k) = SameKind a b
