
module BadTelescope2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data SameKind :: k -> k -> Type

foo :: forall a k (b :: k). SameKind a b
foo = undefined

