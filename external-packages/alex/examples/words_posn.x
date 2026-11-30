-- Performance test; run with input /usr/dict/words, for example
{
module Main (main) where
import Data.Eq ((==))
import Control.Monad (fail, (>>))
import GHC.IsList (fromList, fromListN, toList)
import Prelude (fromInteger, fromRational, negate)
import Control.Monad (Monad((>>=)))
}

%wrapper "posn"

words :-

$white+			;
[A-Za-z0-9\'\-]+	{ \p s -> () }

{
main = do
 s <- getContents
 print (length (alexScanTokens s))
}
