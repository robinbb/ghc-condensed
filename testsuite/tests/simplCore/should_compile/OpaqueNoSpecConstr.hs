module OpaqueNoSpecConstr where

import Data.Int (Int)

import GHC.Exts ( SpecConstrAnnotation(..) )
import Prelude (error)

data SPEC = SPEC | SPEC2
{-# ANN type SPEC ForceSpecConstr #-}

-- Would normally induce a SpecConstr on the constructors of SPEC
loop :: SPEC -> [Int] -> [Int] -> [Int]
loop SPEC z [] = z
loop SPEC z (x:xs) = loop SPEC (x:z) xs
loop _ _ _ = error "loop: unexpected arguments"
{-# OPAQUE loop #-}
