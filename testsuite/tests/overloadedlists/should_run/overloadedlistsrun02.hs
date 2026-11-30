{-# LANGUAGE OverloadedLists, TypeFamilies #-}

import Control.Monad ((>>))
import System.IO (print)
import qualified Data.Set as S
import GHC.Exts

main = do print ([] :: (S.Set Int))
          print (['a','b','c'] :: (S.Set Char))
          print (['a','c'..'g'] :: (S.Set Char))
