module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import BuildToolLibrary (buildToolLibraryVersion)
import System.Environment

main = do
  (_:source:target:_) <- getArgs
  writeFile target . unlines . map replaceVersion . lines =<< readFile source

replaceVersion "    BUILD_TOOL_VERSION" = "    " ++ show buildToolLibraryVersion
replaceVersion line                     = line
