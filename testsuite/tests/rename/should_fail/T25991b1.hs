{-# LANGUAGE TypeFamilies #-}

module T25991b1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T25991b_helper (C((#)))

type S a b = a # b