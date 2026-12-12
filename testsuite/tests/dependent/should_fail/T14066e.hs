{-# LANGUAGE MonoLocalBinds #-}

module T14066e where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Proxy

-- this should fail because the dependency between b and c can't be
-- determined in the type signature
h :: forall a. a -> ()
h _ = ()
  where
    _j :: forall c b. Proxy a -> Proxy b -> Proxy c -> Proxy b
    _j _ (p1 :: Proxy b') (_p2 :: Proxy c') = (p1 :: Proxy (b' :: c'))
