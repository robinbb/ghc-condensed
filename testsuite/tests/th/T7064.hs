{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude

import T7064a

$(decls)

main = hsToTh
