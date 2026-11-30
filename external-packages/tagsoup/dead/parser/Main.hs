
module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=))
import Prelude (fromInteger, fromRational, negate)

import Data.List (head, length, lookup, map, maximum, replicate, unlines,
                  unwords, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right))
import Data.Tuple (fst)
import Data.Function (($), (.))
import Control.Monad (Monad((>>)))
import Data.String (String)
import System.IO (IO, print, putStr, putStrLn)
import Prelude (Num((+), (-)))

import Compiler.Resolve
import Compiler.Parser
import Compiler.OptimiseLp
import Compiler.CodeGen
import Compiler.OptimiseHs

main = do
    src <- readFile "tagsoup2.txt"
    pre <- readFile "Prefix.hs"
    let code = show $ optimiseHs $ codeGen $ optimiseLp $ resolve $ parse src
    writeFile "../Text/HTML/TagSoup/Generated/Parser.hs" (pre ++ code)
