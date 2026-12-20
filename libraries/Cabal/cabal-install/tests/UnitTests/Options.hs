module UnitTests.Options
  ( OptionShowSolverLog (..)
  , OptionMtimeChangeDelay (..)
  , extraOptions
  )
where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True))
import Data.Function (($), (.))
import Data.Functor (Functor(fmap))
import Control.Monad (Monad(return))
import Data.Int (Int)

import Data.Proxy

import Test.Tasty.Options
import Text.Show (show)

{-------------------------------------------------------------------------------
  Test options
-------------------------------------------------------------------------------}

extraOptions :: [OptionDescription]
extraOptions =
  [ Option (Proxy :: Proxy OptionShowSolverLog)
  , Option (Proxy :: Proxy OptionMtimeChangeDelay)
  ]

newtype OptionShowSolverLog = OptionShowSolverLog Bool

instance IsOption OptionShowSolverLog where
  defaultValue = OptionShowSolverLog False
  parseValue = fmap OptionShowSolverLog . safeReadBool
  optionName = return "show-solver-log"
  optionHelp = return "Show full log from the solver"
  optionCLParser = flagCLParser Nothing (OptionShowSolverLog True)

newtype OptionMtimeChangeDelay = OptionMtimeChangeDelay Int

instance IsOption OptionMtimeChangeDelay where
  defaultValue = OptionMtimeChangeDelay 10000
  showDefaultValue (OptionMtimeChangeDelay v) = Just (show v)
  parseValue = fmap OptionMtimeChangeDelay . safeRead
  optionName = return "mtime-change-delay"
  optionHelp =
    return $
      "How long to wait before attempting to detect"
        ++ "file modification, in microseconds"
