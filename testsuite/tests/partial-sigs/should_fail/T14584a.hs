{-# OPTIONS_GHC -fdefer-type-errors #-}     -- Very important to this bug!
{-# Language PartialTypeSignatures #-}
{-# Language AllowAmbiguousTypes #-}
{-# Language TypeApplications #-}

module T14584a where

import Data.Function (id)

f :: forall m. ()
f = id @m :: _

g :: forall m. ()
g = let h = id @m
    in h
