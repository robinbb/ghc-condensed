{-# LANGUAGE TypeApplications, GADTs #-}

module ExplicitSpecificity2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy
import Data.Kind

data T a where C :: forall {k} (a::k). Proxy a -> T a

bar :: ()
bar = let _x = C @Type @Int Proxy
      in ()
