{-# LANGUAGE TemplateHaskell, UnboxedTuples #-}

module TH_unboxedSingleton where

import Prelude

f :: () -> (# Int #)
f () = $( [| (# 3 #) |] )

