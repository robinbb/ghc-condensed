{-# LANGUAGE Haskell2010, TypeOperators, TemplateHaskell #-}

import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import System.IO (putStrLn)
import Language.Haskell.TH (runQ)
import Language.Haskell.TH.Ppr (pprint)

main =
  runQ [d|class a ## b|]
  >>= putStrLn . pprint
