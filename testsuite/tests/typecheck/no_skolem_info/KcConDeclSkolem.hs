{-# LANGUAGE GADTs #-}

module KcConDeclSkolem where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import Data.Proxy

data G a where
  D :: Proxy (a :: k) -> Proxy (b :: k) -> G (a b)
