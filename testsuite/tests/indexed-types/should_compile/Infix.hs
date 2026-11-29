{-# LANGUAGE TypeFamilies, TypeOperators #-}

-- Test infix type constructors in type families

module Infix where

import Data.Int (Int)

type family x :+: y
type instance Int :+: Int = Int

