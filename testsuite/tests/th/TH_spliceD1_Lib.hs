{-# LANGUAGE TemplateHaskell #-}

module TH_spliceD1_Lib where
import Data.Function (($))
import Control.Monad (sequence)
import Prelude (undefined)
import Language.Haskell.TH

foo :: Q [Dec]
foo = sequence [funD (mkName "f")
       [
         clause
           ([varP $ mkName "c",varP $ mkName "c"])
           (normalB $ [| undefined |])
           []
       ]]
