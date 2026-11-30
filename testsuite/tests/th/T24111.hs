{-# LANGUAGE Haskell2010, PatternSynonyms, TemplateHaskell, ViewPatterns #-}

import Control.Monad ((>>))
import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import Data.Int (Int)
import Data.String (String)
import Text.Read (read)
import System.IO (putStrLn)
import Language.Haskell.TH (runQ)
import Language.Haskell.TH.Ppr (pprint)

main = do
  runQ [d|pattern (:+) :: Int -> Int -> (Int, Int);
          pattern x :+ y = (x, y)|] >>= putStrLn . pprint
  runQ [d|pattern A :: Int -> String;
          pattern A n <- (read -> n) where {
            A 0 = "hi";
            A 1 = "bye"}|] >>= putStrLn . pprint
