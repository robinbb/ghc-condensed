{-# LANGUAGE TemplateHaskell #-}

-- #2674

module ShouldFail where

import Prelude

import Language.Haskell.TH

$(return [FunD (mkName "foo") []])
