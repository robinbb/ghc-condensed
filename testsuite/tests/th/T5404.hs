{-# LANGUAGE TemplateHaskell #-}

module T5404 where

import Prelude

foobar :: Int
foobar = $([|
      let
        bar :: Int
        bar = 5
      in bar
   |])

