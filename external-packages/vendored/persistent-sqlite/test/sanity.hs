{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
import Data.String (fromString)
import Prelude  -- prelude-imports: no dump; list the names by hand
import Control.Monad.Logger

import Database.Persist.Sqlite

$(return []) -- just force TH to run

main :: IO ()
main = runStderrLoggingT $ withSqliteConn ":memory:" $ runSqlConn waitForDatabase
