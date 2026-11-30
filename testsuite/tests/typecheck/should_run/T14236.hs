{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE MagicHash #-}
import Control.Monad ((>>))
import Data.Function (($))
import Data.String (String)
import System.IO (print)
import GHC.Exts
import Type.Reflection

main = do
    case typeRep @(Int -> Char) of
      App a b -> print (a, b)

    case typeRep @(Int# -> Char) of
      App a b -> print (a, b)

    case typeRep @(Int# -> Char) of
      App a b -> print $ App a (typeRep @String)
