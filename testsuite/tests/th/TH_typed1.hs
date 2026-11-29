{-# LANGUAGE TemplateHaskell #-}

module Main where

import System.IO (print)

import Language.Haskell.TH

main = print $$( $(typedBracketE [| 'x' |]) )
