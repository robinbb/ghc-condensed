{-# LANGUAGE TemplateHaskell #-}

module ShouldFail where

import Prelude

import Language.Haskell.TH

$(return [FunD (mkName "foo") [Clause [] (GuardedB []) []]])
