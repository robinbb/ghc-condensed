
module BadTelescope where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data SameKind :: k -> k -> Type

data X a k (b :: k) (c :: SameKind a b)
