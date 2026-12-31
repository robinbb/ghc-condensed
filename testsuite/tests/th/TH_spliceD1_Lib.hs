{-# LANGUAGE TemplateHaskell #-}

module TH_spliceD1_Lib where
import Prelude
import Language.Haskell.TH

foo :: Q [Dec]
foo = sequence [funD (mkName "f")
       [
         clause
           ([varP $ mkName "c",varP $ mkName "c"])
           (normalB $ [| undefined |])
           []
       ]]
