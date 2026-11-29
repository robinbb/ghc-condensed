{-# LANGUAGE TemplateHaskell #-}

module TH_cvt_InvalidTypeInstanceHeader where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(return [DataInstD [] Nothing WildCardT Nothing [] []])
