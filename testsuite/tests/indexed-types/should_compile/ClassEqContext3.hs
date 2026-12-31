
module ClassEqContext  where 

import Prelude

class a ~ b => C a b

instance C Char Char
