{-# LANGUAGE TemplateHaskell #-}

module T2386_Lib(ExportedAbstract(..), makeOne) where

import Data.Bool (Bool)
import Data.String (String)

data ExportedAbstract = Yay String | NonYay Bool

makeOne = [| Yay "Yep" |]
