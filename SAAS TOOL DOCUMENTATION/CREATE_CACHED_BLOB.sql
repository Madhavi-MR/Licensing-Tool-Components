create or replace function create_cached_blob( p_file in blob ) return blob 
is
    l_blob blob;
begin
    dbms_lob.createtemporary( lob_loc => l_blob, cache => true );
    dbms_lob.copy( 
        dest_lob => l_blob, 
        src_lob  => p_file, 
        amount   => dbms_lob.lobmaxsize);

    return l_blob;
end create_cached_blob;
/