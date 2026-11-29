
module BadTelescope5 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import Data.Proxy

data SameKind :: k -> k -> Type

bar :: forall a k (b :: k) (c :: Proxy b) (d :: Proxy a). Proxy c -> SameKind b d
bar = undefined
