> module Libfuns

	Module for local dummy parallel annotations

>               (par, plist, seq)
> where


> import Prelude (seq)
> par _ y =  y

> plist l = par (pl l) l
>               where
>               pl [] = []
>               pl (a:l') = par a (pl l')

	
> --1.3:seq x y = y	
		
