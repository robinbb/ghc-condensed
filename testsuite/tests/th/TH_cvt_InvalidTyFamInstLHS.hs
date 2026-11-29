{-# LANGUAGE TemplateHaskell #-}

module TH_cvt_InvalidTyFamInstLHS where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(return [TySynInstD (TySynEqn Nothing WildCardT (ConT (mkName "Int")))])
