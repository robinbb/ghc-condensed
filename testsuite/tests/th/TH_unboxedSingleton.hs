{-# LANGUAGE TemplateHaskell, UnboxedTuples #-}

module TH_unboxedSingleton where

import Prelude (fromInteger)

import Data.Int (Int)

f :: () -> (# Int #)
f () = $( [| (# 3 #) |] )

