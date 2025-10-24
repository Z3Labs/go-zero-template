package {{.PackageName}}

import (
	"context"
	"time"

	"github.com/zeromicro/go-zero/core/stores/mon"
	"go.mongodb.org/mongo-driver/bson"
)

type (
	{{.TypePascal}} struct {
		Id          string    `bson:"_id,omitempty" json:"id,omitempty"`
		// TOTO: Add your fields here
		CreatedTime time.Time `bson:"createdTime"   json:"createdTime"`
		UpdatedTime time.Time `bson:"updatedTime"   json:"updatedTime"`
	}

	{{.TypePascal}}Model interface {
		Insert(ctx context.Context, {{.TypeCamel}} *{{.TypePascal}}) error
		Update(ctx context.Context, {{.TypeCamel}} *{{.TypePascal}}) error
		Delete(ctx context.Context, id string) error
		FindById(ctx context.Context, id string) (*{{.TypePascal}}, error)
		Search(ctx context.Context, cond *{{.TypePascal}}Cond) ([]*{{.TypePascal}}, error)
		Count(ctx context.Context, cond *{{.TypePascal}}Cond) (int64, error)
	}

	default{{.TypePascal}}Model struct {
		model *mon.Model
	}

	{{.TypePascal}}Cond struct {
		Id  string
		Ids []string
	}
)

func New{{.TypePascal}}Model(url, db string) {{.TypePascal}}Model {
	return &default{{.TypePascal}}Model{
		model: mon.MustNewModel(url, db, "{{.TypePascal}}"),
	}
}

func (c *{{.TypePascal}}Cond) genCond() bson.M {
	filter := bson.M{}

	if c.Id != "" {
		filter["_id"] = c.Id
	} else if len(c.Ids) > 0 {
		filter["_id"] = bson.M{"$in": c.Ids}
	}

	return filter
}

func (m *default{{.TypePascal}}Model) Insert(ctx context.Context, {{.TypeCamel}} *{{.TypePascal}}) error {
	{{.TypeCamel}}.CreatedTime = time.Now()
	{{.TypeCamel}}.UpdatedTime = time.Now()
	
	_, err := m.model.InsertOne(ctx, {{.TypeCamel}})
	return err
}

func (m *default{{.TypePascal}}Model) Update(ctx context.Context, {{.TypeCamel}} *{{.TypePascal}}) error {
	{{.TypeCamel}}.UpdatedTime = time.Now()
	
	_, err := m.model.UpdateOne(
		ctx,
		bson.M{"_id": {{.TypeCamel}}.Id},
		bson.M{"$set": {{.TypeCamel}}},
	)
	return err
}

func (m *default{{.TypePascal}}Model) Delete(ctx context.Context, id string) error {
	_, err := m.model.DeleteOne(ctx, bson.M{"_id": id})
	return err
}

func (m *default{{.TypePascal}}Model) FindById(ctx context.Context, id string) (*{{.TypePascal}}, error) {
	var {{.TypeCamel}} {{.TypePascal}}
	err := m.model.FindOne(ctx, &{{.TypeCamel}}, bson.M{"_id": id})
	if err != nil {
		return nil, err
	}
	return &{{.TypeCamel}}, nil
}

func (m *default{{.TypePascal}}Model) Search(ctx context.Context, cond *{{.TypePascal}}Cond) ([]*{{.TypePascal}}, error) {
	var result []*{{.TypePascal}}
	filter := cond.genCond()

	err := m.model.Find(ctx, &result, filter)
	if err != nil {
		return nil, err
	}
	return result, nil
}

func (m *default{{.TypePascal}}Model) Count(ctx context.Context, cond *{{.TypePascal}}Cond) (int64, error) {
	count, err := m.model.CountDocuments(ctx, cond.genCond())
	return count, err
} 