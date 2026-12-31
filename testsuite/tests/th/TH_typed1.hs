{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude

import Language.Haskell.TH

main = print $$( $(typedBracketE [| 'x' |]) )
