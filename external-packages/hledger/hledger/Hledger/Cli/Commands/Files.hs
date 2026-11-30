{-|

The @files@ command lists included files.

-}

{-# LANGUAGE TemplateHaskell #-}

module Hledger.Cli.Commands.Files (
  filesmode
 ,files
) where

import Data.Eq ((==))
import Control.Monad ((>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (filter, map)
import Data.Maybe (Maybe(Just), maybe)
import Data.Either (either)
import Data.Tuple (fst)
import Data.Function (id, ($), (.))
import Control.Monad (MonadFail(fail), mapM, mapM_)
import Control.Applicative (Applicative(pure))
import System.IO (IO, putStrLn)

import Data.Text qualified as T
import Safe (headMay)

import Hledger
import Hledger.Cli.CliOptions


-- | Command line options for this command.
filesmode = hledgerCommandMode
  $(embedFileRelative "Hledger/Cli/Commands/Files.txt")
  []
  cligeneralflagsgroups2
  hiddenflags
  ([], Just $ argsFlag "[REGEX]")

-- | The files command.
files :: CliOpts -> Journal -> IO ()
files CliOpts{rawopts_=rawopts} j = do
  let args = listofstringopt "args" rawopts
  regex <- mapM (either fail pure . toRegex . T.pack) $ headMay args
  let fs = maybe id (filter . regexMatch) regex
              $ map fst
              $ jfiles j
  mapM_ putStrLn fs
