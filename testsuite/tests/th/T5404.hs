{-# LANGUAGE TemplateHaskell #-}

module T5404 where

import Data.Int (Int)

foobar :: Int
foobar = $([|
      let
        bar :: Int
        bar = 5
      in bar
   |])

