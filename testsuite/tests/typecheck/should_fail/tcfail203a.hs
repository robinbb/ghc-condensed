-- trac #2806

{-# LANGUAGE MagicHash, UnboxedTuples, BangPatterns #-}

module Foo where

import Prelude (fromInteger)

import GHC.Base

fail10 = 'a'
    where !(_b, ~(_c, (I# _x))) = (True, (False, 5))
