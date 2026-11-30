{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude (fromInteger)

import T7064a

$(decls)

main = hsToTh
