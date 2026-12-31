{-# LANGUAGE TypeOperators #-}

-- Test infix type constructors in type families

module Infix where

import Prelude

type family x :+: y
type instance Int :+: Int = Int

