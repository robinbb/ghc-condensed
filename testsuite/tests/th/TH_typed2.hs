{-# LANGUAGE TemplateHaskell #-}

module Main where

import Data.Function (($))
import System.IO (print)

import Language.Haskell.TH

main = print $( typedSpliceE $ typedBracketE [| 'y' |] )
