module T16635c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy (Proxy(..))
import GHC.Types (Type)

f :: forall a. ()
f = let _g :: (Proxy a :: forall a . Type)
        _g = Proxy
    in ()
