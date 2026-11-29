{-# LANGUAGE Haskell2010, RoleAnnotations, TemplateHaskell, TypeOperators #-}

import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import System.IO (putStrLn)
import Language.Haskell.TH (runQ)
import Language.Haskell.TH.Ppr (pprint)

main =
  runQ [d|
         data a ## b
         type role (##) nominal nominal
       |]
  >>= putStrLn . pprint
