{-# LANGUAGE TemplateHaskell #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(return [FunD (mkName "foo") [Clause [] (NormalB $ CompE [ParS []]) []]])
