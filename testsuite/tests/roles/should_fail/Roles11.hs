{-# LANGUAGE GADTs, RoleAnnotations #-}

module Roles11 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type role T2 representational
data T2 a where
  K2 :: T2 Int

