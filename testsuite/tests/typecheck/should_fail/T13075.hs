{-# LANGUAGE BangPatterns #-}

module Main where

import Prelude

!(Just x) = Nothing

main = putStrLn "hi there!"
