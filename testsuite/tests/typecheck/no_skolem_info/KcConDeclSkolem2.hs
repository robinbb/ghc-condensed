{-# LANGUAGE GADTs #-}

module KcConDeclSkolem2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import Data.Proxy

data D a = MkD (a a)
