{-# LANGUAGE Haskell2010 #-}

module T1133A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T1133Aa

newtype X = X Int deriving Enum
