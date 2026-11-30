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
> import System(getArgs)
> import Data.Maybe(fromJust)
> import FiniteMap(fmToList,lookupFM)
> import Expr


> main 
>  = do
>	[s] <- getArgs
>	test s

> test s 
>  = do
>	case doParse $ map (:[]) $ lexer s of 
>	  ParseOK r f -> do 
>			    putStrLn $ "Ok " ++ show r ++ "\n" 
>					++ unlines (map show $ fmToList f)
>			    let ms = decode (forest_lookup f) r ::[IO Int]
>			    mapM_ (\ma -> catch ma (\_ -> return 0) >>= print) ms
>	  ParseEOF f  -> do 
>			    putStrLn $ "Premature end of input:\n" 
>					++ unlines (map show $ fmToList f)
>	  ParseError ts f -> do 
>			    putStrLn $ "Error: " ++ show ts

> forest_lookup f i 
>  = fromJust $ lookupFM f i 
