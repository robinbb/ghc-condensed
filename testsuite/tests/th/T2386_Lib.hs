{-# LANGUAGE TemplateHaskell #-}

module T2386_Lib(ExportedAbstract(..), makeOne) where

import Prelude

data ExportedAbstract = Yay String | NonYay Bool

makeOne = [| Yay "Yep" |]
