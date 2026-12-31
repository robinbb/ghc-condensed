{-# LANGUAGE Haskell2010, TemplateHaskell #-}

import Prelude
import Language.Haskell.TH (runQ)
import Language.Haskell.TH.Ppr (pprint)

main = runQ [d| f ((a :: [Char]) :: String) = (a :: [Char]) :: String |] >>= putStrLn . pprint
