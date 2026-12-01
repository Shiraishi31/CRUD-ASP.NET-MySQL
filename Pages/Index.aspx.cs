using System;
using System.Configuration;
using System.Data;
using System.Web.UI.WebControls;
using MySql.Data.MySqlClient;

namespace CRUD.Pages
{
    public partial class Index : System.Web.UI.Page
    {
        // Conexión a MySQL. La cadena "conexion" se lee del Web.config (sección <connectionStrings>)
        readonly MySqlConnection con = new MySqlConnection(ConfigurationManager.ConnectionStrings["conexion"].ConnectionString);

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack) // Solo la primera vez que se abre la página
            {
                cargarTabla();
            }
        }

        // Llena el GridView con los usuarios activos usando el procedimiento sp_load
        void cargarTabla()
        {
            using (MySqlCommand cmd = new MySqlCommand("sp_load", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                con.Open();

                using (MySqlDataAdapter da = new MySqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvusuarios.DataSource = dt;
                    gvusuarios.DataBind();
                }
            }
            con.Close();
        }

        // Abre el formulario CRUD.aspx en modo Crear
        protected void BtnCreate_Click(object sender, EventArgs e)
        {
            Response.Redirect("~/Pages/CRUD.aspx?op=C");
        }

        // Abre el formulario CRUD.aspx en modo Consulta, enviando el id por la URL
        protected void BtnRead_Click(object sender, EventArgs e)
        {
            string id = ((Button)sender).CommandArgument;
            Response.Redirect("~/Pages/CRUD.aspx?id=" + id + "&op=R");
        }

        // Abre el formulario CRUD.aspx en modo Modificar, enviando el id por la URL
        protected void BtnUpdate_Click(object sender, EventArgs e)
        {
            string id = ((Button)sender).CommandArgument;
            Response.Redirect("~/Pages/CRUD.aspx?id=" + id + "&op=U");
        }

        // Eliminar funciona aquí mismo en el Index (eliminación lógica con sp_delete)
        protected void BtnDelete_Click(object sender, EventArgs e)
        {
            // 1. Identificamos cuál botón fue el que se presionó
            Button BtnEliminar = (Button)sender;

            // 2. Extraemos el ID que guardó el CommandArgument de esa fila
            string id = BtnEliminar.CommandArgument;

            // 3. Validamos que el ID no esté vacío antes de continuar
            if (!string.IsNullOrEmpty(id))
            {
                // 4. Ejecutamos el procedimiento almacenado de eliminación lógica
                using (MySqlCommand cmd = new MySqlCommand("sp_delete", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("_idUsuario", MySqlDbType.Int32).Value = Convert.ToInt32(id);

                    con.Open();
                    cmd.ExecuteNonQuery();
                    con.Close();
                }

                // 5. Refrescamos la tabla para que el usuario desaparezca visualmente
                cargarTabla();
            }
        }
    }
}
