module Test.Framework.Runners.Console.Colors where

import Data.Bool (Bool(False, True))

import Text.PrettyPrint.ANSI.Leijen ( green, red, Doc )


colorFail, colorPass :: Doc -> Doc
colorFail = red
colorPass = green

colorPassOrFail :: Bool -> Doc -> Doc
colorPassOrFail True  = colorPass
colorPassOrFail False = colorFail
