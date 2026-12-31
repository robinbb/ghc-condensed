{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude

import Language.Haskell.TH

main = print $( typedSpliceE $ typedBracketE [| 'y' |] )
