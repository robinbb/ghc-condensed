{-# LANGUAGE TypeFamilies #-}

module T13092c_4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T13092c_3

type instance F (a, Char) = String
