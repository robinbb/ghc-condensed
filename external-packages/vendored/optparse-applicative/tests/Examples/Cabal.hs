{-# LANGUAGE CPP #-}
module Examples.Cabal where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Tuple (uncurry)
import Data.Bool (Bool)
import Data.Function (($), (.))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show)
import System.IO (FilePath, IO, print)

import Options.Applicative
import Options.Applicative.Arrows

import Data.Monoid

#if __GLASGOW_HASKELL__ <= 702
(<>) :: Monoid a => a -> a -> a
(<>) = mappend
#endif

data Args = Args CommonOpts Command
  deriving Show

data CommonOpts = CommonOpts
  { optVerbosity :: Int }
  deriving Show

data Command
  = Install ConfigureOpts InstallOpts
  | Update
  | Configure ConfigureOpts
  | Build BuildOpts
  deriving Show

data InstallOpts = InstallOpts
  { instReinstall :: Bool
  , instForce :: Bool }
  deriving Show

data ConfigureOpts = ConfigureOpts
  { configTests :: Bool
  , configFlags :: [String] }
  deriving Show

data BuildOpts = BuildOpts
  { buildDir :: FilePath }
  deriving Show


parser :: Parser Args
parser = runA $
      asA commonOpts
  &&& (asA . hsubparser)
        ( command "install"
          (info installParser
                (progDesc "Installs a list of packages"))
       <> command "update"
          (info updateParser
                (progDesc "Updates list of known packages"))
       <> command "configure"
          (info configureParser
                (progDesc "Prepare to build the package"))
       <> command "build"
          (info buildParser
                (progDesc "Make this package ready for installation")) )
  >>> arr (uncurry Args)
  >>> A (simpleVersioner "0.0.0") >>> A helper

commonOpts :: Parser CommonOpts
commonOpts = CommonOpts
  <$> option auto
      ( short 'v'
     <> long "verbose"
     <> metavar "LEVEL"
     <> help "Set verbosity to LEVEL"
     <> value 0 )

installParser :: Parser Command
installParser = runA $
      asA configureOpts
  &&& asA installOpts
  >>> arr (uncurry Install)

installOpts :: Parser InstallOpts
installOpts = runA $
      asA (switch (long "reinstall"))
  &&& asA (switch (long "force-reinstall"))
  >>> arr (\(reinst, force) -> InstallOpts
             { instReinstall = reinst
             , instForce = force })

updateParser :: Parser Command
updateParser = pure Update

configureParser :: Parser Command
configureParser = runA $
      asA configureOpts
  >>> arr Configure

configureOpts :: Parser ConfigureOpts
configureOpts = runA $
      (asA . switch)
        ( long "enable-tests"
       <> help "Enable compilation of test suites" )
  &&& (asA . many . strOption)
        ( short 'f'
       <> long "flags"
       <> metavar "FLAGS"
       <> help "Enable the given flag" )
  >>> arr (uncurry ConfigureOpts)

buildParser :: Parser Command
buildParser = runA $
      asA buildOpts
  >>> arr Build

buildOpts :: Parser BuildOpts
buildOpts = runA $
      (asA . strOption)
        ( long "builddir"
       <> metavar "DIR"
       <> value "dist" )
  >>> arr BuildOpts

pinfo :: ParserInfo Args
pinfo = info parser
  ( progDesc "An example modelled on cabal" )

main :: IO ()
main = do
  r <- customExecParser (prefs helpShowGlobals) pinfo
  print r
