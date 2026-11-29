{-# LANGUAGE GHC2021 #-}
module Roles5 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a
class C a
type S a = Int

type role T nominal
type role C representational
type role S phantom
