{-# LANGUAGE TemplateHaskell #-}

module TH_cvt_IllegalDeclaration where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(return [InstanceD Nothing [] (ConT (mkName "Foo"))
    [DataD [] (mkName "Bar") [] Nothing [] []]])
