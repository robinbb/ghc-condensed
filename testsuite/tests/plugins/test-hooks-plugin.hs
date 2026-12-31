{-# OPTIONS -fplugin=Hooks.MetaPlugin #-}
{-# LANGUAGE TemplateHaskell #-}
module Main where

import Prelude

main :: IO ()
main = print $( [|1|] )
