{-# LANGUAGE Strict #-}
module Main where

import Prelude (fromInteger)
import Prelude (error, ($))

import Data.Bool (Bool(False))
import Data.Function (id)
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import Data.Int (Int)

import Debug.Trace

main = let !() = (\case { False -> (); _ -> error "main: unexpected value" }) $ trace "no binders" False -- evaluated

           _a :: a -> a
           _a = trace "polymorphic" id -- evaluated

           _f :: Eq a => a -> a -> Bool
           _f = trace "overloaded" (==) -- not evaluated

           _xs :: [Int]
           _xs = (trace "recursive" (:) 1 _xs) -- evaluated
       in return ()
