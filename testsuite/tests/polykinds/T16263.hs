{-# LANGUAGE GADTs, EmptyDataDecls #-}

module T16263 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data Q :: Eq a => Type where {}
