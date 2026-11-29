{-# LANGUAGE TemplateHaskell #-}

module TH_cvt_DefaultDataInstDecl where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(return [ClassD [] (mkName "Foo") [] []
    [DataInstD [] Nothing (ConT (mkName "Bar")) Nothing [] []]])
