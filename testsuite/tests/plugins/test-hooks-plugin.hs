{-# OPTIONS -fplugin=Hooks.MetaPlugin #-}
{-# LANGUAGE TemplateHaskell #-}
module Main where

import System.IO (IO, print)

main :: IO ()
main = print $( [|1|] )
