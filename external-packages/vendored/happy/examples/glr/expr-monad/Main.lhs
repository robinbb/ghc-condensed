> module Main where
> import Control.Monad (fail)
> import Prelude (fromInteger, fromRational, negate)
> import Data.List (break, concat, elem, last, length, map, null, take,
>                   takeWhile, unlines, words, (++))
> import Data.Maybe (Maybe(Just, Nothing))
> import Data.Either (Either(Left, Right))
> import Data.Tuple (fst)
> import Data.Bool (Bool, not, otherwise, (&&))
> import Data.Function (($))
> import Control.Monad (Monad(return, (>>), (>>=)))
> import Data.Eq (Eq((/=), (==)))
> import Data.Ord (Ord((>)))
> import Data.String (String)
> import Text.Show (Show(show))
> import System.IO (IO, putStr, putStrLn, readFile, writeFile)
> import Prelude (Num((-)), error)
> import System.IO.Error(catchIOError)
> import System.Environment(getArgs)
> import Data.Maybe(fromJust)
> import qualified Data.Map as Map
> import Expr

#include "DV_lhs"

This requires CPP / preprocessing; use Hugs.lhs for tests with Hugs

> main 
>  = do
>	[s] <- getArgs
>	case doParse $ map (:[]) $ lexer s of 
>	  ParseOK r f -> do 
>			    putStrLn $ "Ok " ++ show r ++ "\n" 
>						++ unlines (map show $ Map.toList f)
>			    let ms = decode (forest_lookup f) r ::[IO Int]
>			    mapM_ (\ma -> catchIOError ma (\_ -> return 0) >>= print) ms
>			    toDV $ Map.toList f
>	  ParseEOF f  -> do 
>			    putStrLn $ "Premature end of input:\n" 
>						++ unlines (map show $ Map.toList f)
>			    toDV $ Map.toList f 
>	  ParseError ts f -> do 
>			    putStrLn $ "Error: " ++ show ts
>			    toDV $ Map.toList f 

> forest_lookup f i 
>  = fromJust $ Map.lookup i f
