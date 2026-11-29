module Mine where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Database
data Mine = Mine Database
mine = "mine" ++ databaseName
