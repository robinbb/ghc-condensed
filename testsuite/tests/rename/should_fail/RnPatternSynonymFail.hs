{-# LANGUAGE TemplateHaskell #-}
module RnPatternSynonymFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(pure [ PatSynD (mkName "None") (PrefixPatSyn []) ImplBidir (ConP 'Nothing [] [])])
