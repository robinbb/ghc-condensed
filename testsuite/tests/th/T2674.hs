{-# LANGUAGE TemplateHaskell #-}

-- #2674

module ShouldFail where

import Control.Monad (Monad(return))

import Language.Haskell.TH

$(return [FunD (mkName "foo") []])
