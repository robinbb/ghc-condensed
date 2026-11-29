{-# LANGUAGE TemplateHaskell #-}

module TH_cvt_GadtNoCons where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(return [DataD [] (mkName "T") [] Nothing
    [GadtC [] [] (ConT (mkName "T"))] []])
