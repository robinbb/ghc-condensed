


module T14066 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind ( Type )
import Data.Type.Equality
import Data.Proxy
import GHC.Exts

data SameKind :: k -> k -> Type

f (_x :: Proxy a) = let _g :: forall k (b :: k). SameKind a b
                        _g = undefined
                    in ()
