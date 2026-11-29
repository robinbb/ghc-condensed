{-# LANGUAGE Haskell2010, TemplateHaskell #-}

import Data.Char (Char)
import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import Data.String (String)
import System.IO (putStrLn)
import Language.Haskell.TH (runQ, Type (UnboxedSumT, UnboxedTupleT))
import Language.Haskell.TH.Ppr (pprint)

main = runQ [d| f ((a :: [Char]) :: String) = (a :: [Char]) :: String |] >>= putStrLn . pprint
