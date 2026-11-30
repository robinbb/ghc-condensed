
module Main(main) where

import Data.Eq ((==))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right))
import Data.Tuple (fst)
import Data.Function (($), (.))
import Data.String (String)
import System.IO (IO, print, putStr, putStrLn)
import Prelude (Num((+), (-)))

import Control.Monad
import Data.List
import Data.Generics.PlateData

import HSE
import Type
import Convert
import qualified Desugar
import Supercompile
import Translate
import System.Environment


main :: IO ()
main = do
    args <- getArgs
    if "translate" `elem` args then
        translate
     else
        mapM_ optimise args


optimise x = do
    prog <- fmap fromParseResult $ parseFile $ "TagSoup/Generate/programs/" ++ x ++ ".hs"
    res <- return $ output $ supercompiler $ input $ moduleDecls prog
    writeFile ("TagSoup/Generate/programs/" ++ x ++ ".opt") $
        unlines $ concatMap (lines . prettyPrint) res
