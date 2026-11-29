{-# LANGUAGE TypeApplications #-}


module T13738 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Coerce
import Data.Proxy

foo x = coerce @(forall (a :: k). Proxy a -> Int)
               @(forall (a :: k). Proxy a -> Int)
        x
