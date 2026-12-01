<%@ Page Title="Inicio" Language="C#" MasterPageFile="~/MP.Master" AutoEventWireup="true" CodeBehind="Index.aspx.cs" Inherits="CRUD.Pages.Index" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <form runat="server">
        <div class="mx-auto text-center" style="width:300px">
            <h2>Listado de Registros</h2>
        </div>
        <br />
        <div class="container">
            <div class="row">
                <div class="col">
                    <asp:Button runat="server" ID="btnCreate" CssClass="btn btn-success form-control" Text="Crear Registro" OnClick="BtnCreate_Click" />
                </div>
            </div>
            <br />
            <div class="table-responsive">
                <asp:GridView ID="gvusuarios" runat="server" CssClass="table table-borderless table-hover" EmptyDataText="No hay registros para mostrar.">
                    <Columns>
                        <asp:TemplateField HeaderText="Opciones del Administrador">
                            <ItemTemplate>
                                <%-- Usamos CommandName para diferenciar la acción y CommandArgument para llevar el ID --%>
                                <asp:Button runat="server" Text="Read" CssClass="btn form-control-sm btn-info" ID="btnRead" OnClick="BtnRead_Click"
                                    CommandName="Leer" CommandArgument='<%# Eval("idUsuario") %>' />
                                <asp:Button runat="server" Text="Update" CssClass="btn form-control-sm btn-warning" ID="btnUpdate" OnClick="BtnUpdate_Click"
                                    CommandName="Actualizar" CommandArgument='<%# Eval("idUsuario") %>' />
                                <asp:Button runat="server" Text="Delete" CssClass="btn form-control-sm btn-danger" ID="btnDelete" OnClick="BtnDelete_Click"
                                    CommandName="Eliminar" CommandArgument='<%# Eval("idUsuario") %>' />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </form>
</asp:Content>
