module App where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Database.MySQL ()
import Database.PostgreSQL ()
import qualified Mine.MySQL
import qualified Mine.PostgreSQL

app = Mine.MySQL.mine ++ " " ++ Mine.PostgreSQL.mine
